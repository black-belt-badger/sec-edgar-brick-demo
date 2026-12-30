{-# LANGUAGE GADTs #-}
module Interaction (chart, manual, keyName, eventName, hint, rowBindings) where

import Data.Char (toLower)
import Data.List (nubBy)
import Data.Function (on)
import qualified TUI.Mockup.SCXML as XML
import Domain
import Model

keyName :: Key -> String
keyName (Named k) = k
keyName (Literal c) = [c]
keyName FormText = "Text"

eventName :: Key -> String
eventName (Named "Esc") = "escape"
eventName (Named k) = map toLower k
eventName _ = "char"

-- An edge key has no transition beyond the list. Omit it from dispatch too.
rowBindings :: Int -> [Binding Browse]
rowBindings i = filter enabled browse
  where
    enabled :: Binding Browse -> Bool
    enabled (Bind _ Previous) = i > 0
    enabled (Bind _ Next) = i + 1 < length sample
    enabled _ = True

hint :: Command m -> String
hint Previous = "previous"
hint Next = "next"
hint First = "first"
hint Last = "last"
hint Begin = "find form"
hint Quit = "quit"
hint Submit = "find first"
hint Erase = "erase"
hint Cancel = "cancel"
hint (TypeForm n) = "type up to " ++ show n ++ " characters"

help :: Command m -> String
help Previous = "Move up one filing. Stop at the first."
help Next = "Move down one filing. Stop at the last."
help First = "Select the first filing."
help Last = "Select the last filing."
help Begin = "Open Find with an empty form field. Keep the current row as the return point."
help Quit = "Close the mockup."
help Submit = "Select the first exact form in display order, ignoring case. On a miss, keep editing."
help Erase = "Remove the last character."
help Cancel = "Discard the draft and restore the previous filing."
help t@(TypeForm _) = "You can " ++ hint t ++ " using ASCII letters, digits, space, slash and hyphen."

firstMatches :: [(String, String)]
firstMatches = nubBy ((==) `on` fst) [(formCode (form row), name) | (name,row) <- sample]

manual :: String
manual = unlines $
  [ "<!-- Generated from design/Model.hs and design/Interaction.hs. -->"
  , "# Find a filing in the offline sample", ""
  , issuer ++ " · " ++ show (length sample) ++ " synthetic filings", ""
  , "Run `./play --generated` from the repository root. Add `--mono` to remove color."
  , "The `>` points to the selected filing. The vertical cursor marks the active input.", ""
  , "## Browse", "" ] ++ table browse ++ ["", "## Find", ""] ++ table findForm ++
  [ "", "In Find, printable shortcuts like `q` are text. A blank query has no match."
  , "Use the accession to check which filing you reached.", ""
  , "| Form | First filing date | Accession |", "| --- | --- | --- |" ] ++
  [ "| `" ++ code ++ "` | " ++ filed row ++ " | `" ++ ref ++ "` |"
  | (code,name) <- firstMatches, Just row <- [lookup name sample],
    let Accession ref = accession row ] ++
  [ "", "“Unavailable” means this sample supplies no filename. A shared period alone"
  , "does not establish what an amendment changed." ]
  where
    table :: [Binding m] -> [String]
    table bindings = ["| Key | Effect |","| --- | --- |"] ++
      [ "| `" ++ keyName k ++ "` | " ++ help cmd ++ " |" | Bind k cmd <- bindings ]

-- Compiler for the trusted, closed fixture vocabulary. Only known names,
-- validated literals, form codes and integers enter the chart expressions.
chart :: String
chart = XML.document "Generated. Change design/Model.hs and regenerate." "browse" $
  [ "  <datamodel>" ++ XML.datum "query" "''" ++ XML.datum "selected" ("'" ++ initial ++ "'") ++ "</datamodel>"
  , "  " ++ XML.stateStart "browse" (Just initial)
  , "    <history id=\"returnRow\" type=\"shallow\"><transition target=\"" ++ initial ++ "\"/></history>" ] ++
  concatMap rowState (zip [0..] names) ++
  [ "  </state>", "  " ++ XML.stateStart "find" (Just "editing")
  , "    <onexit>" ++ XML.assign "query" "''" ++ "</onexit>" ] ++
  concatMap (compile Nothing) findForm ++
  [ "    <state id=\"editing\"/>", "    <state id=\"noMatch\"/>"
  , "  </state>", "  " ++ XML.finalState "closed" ]
  where
    names = map fst sample
    initial = fst firstRecord
    rowState (i,name) =
      [ "    " ++ XML.stateStart name Nothing
      , "      <onentry>" ++ XML.assign "selected" ("'" ++ name ++ "'") ++ "</onentry>" ] ++
      concatMap (compile (Just i)) (rowBindings i) ++ ["    </state>"]

    compile :: Maybe Int -> Binding m -> [String]
    compile pos (Bind key action) = case action of
      Previous -> move (-1)
      Next -> move 1
      First -> go initial
      Last -> go (last names)
      Quit -> go "closed"
      Begin -> go "find"
      Cancel -> go "returnRow"
      TypeForm limit -> [transition "editing"
        ["query.length < " ++ show limit, "/^[A-Za-z0-9 /-]$/.test(_event.data)"]
        (Just "query + _event.data")]
      Erase -> [transition "editing" [] (Just "query.slice(0, -1)")]
      Submit -> [transition name ["query.toUpperCase() === '" ++ code ++ "'"] Nothing
                | (code,name) <- firstMatches] ++ [transition "noMatch" [] Nothing]
      where
        go target = [transition target [] Nothing]
        move n = [line | Just i <- [pos], let j = i+n, j >= 0, j < length names,
                         line <- go (names !! j)]
        event = eventName key
        guards = ["_event.data === '" ++ [c] ++ "'" | Literal c <- [key]]
        transition target extra effect =
          (if pos == Nothing then "    " else "      ") ++
          XML.transition event (guards ++ extra) scope target (XML.assign "query" <$> effect)
          where scope = if target `elem` ["editing","noMatch"] then XML.Internal else XML.External
