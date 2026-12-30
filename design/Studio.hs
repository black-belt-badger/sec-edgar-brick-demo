{-# LANGUAGE GADTs, ScopedTypeVariables, TypeApplications #-}
module Studio (board, fieldName, listTitle) where

import Data.List (intercalate)
import Data.Proxy (Proxy)
import GHC.Records (getField)
import GHC.TypeLits (symbolVal)
import Domain
import Model
import Interaction (keyName, hint)

fieldName :: Field r -> String
fieldName (Field p _ _ _) = symbolVal p

value :: r -> Field r -> String
value r (Field (_ :: Proxy k) _ _ format) = format (getField @k r)

pad :: Int -> String -> String
pad n s = s ++ replicate (n - length s) ' '

-- Quoted YAML scalars for the ASCII fixture. Markup comes only from this renderer.
quote :: String -> String
quote s = "'" ++ concatMap (\c -> if c == '\'' then "''" else [c]) s ++ "'"

paint :: Role -> String -> String
paint role s = "[fg:" ++ ink role ++ "]" ++ s ++ "[/fg]"

text :: String -> String
text s = "{text: " ++ quote s ++ "}"

array :: [String] -> String
array xs = "[" ++ intercalate ", " xs ++ "]"

columnLine :: Maybe Filing -> String
columnLine row = concat [pad width (maybe title (flip value f) row)
                        | f@(Field _ title width _) <- summary]

counter :: Int -> String
counter i = show (i+1) ++ " of " ++ show (length sample)

listTitle :: Int -> String
listTitle i = " Filings   /   " ++ counter i ++ " "

primaryText :: Filing -> String
primaryText r = maybe (paint Unavailable s) (const s) (primary r)
  where s = value r document

reference :: Filing -> String
reference r = let Accession s = accession r in s

report :: Filing -> String
report r = case reportingDate r of
  PeriodEnd d -> "Period end " ++ d
  EventDate d -> "Event date " ++ d

detail :: Filing -> [String]
detail r = map text [pad 11 (formCode (form r)) ++ "Filed " ++ filed r ++ "     " ++ report r,
                     "Accession  " ++ reference r, "Primary    " ++ primaryText r]

comparison :: Filing -> Filing -> String
comparison a b = "{title: " ++ quote (" " ++ report a ++ " ") ++ ", content: " ++ pairContent a b ++ "}"

pairContent :: Filing -> Filing -> String
pairContent a b =
  array (part (paint SelectedLabel "Selected") a ++ [text " "] ++ part "Same period" b ++
         [text " ",text "The sample does not say what changed."])
  where
    part label r = map text [label ++ "   " ++ pad 12 (formCode (form r)) ++ "Filed " ++ filed r,
                             "Accession  " ++ reference r, "Primary    " ++ primaryText r]

-- Use one list of bindings for the key labels, chart and manual.
keys :: [Binding mode] -> String
keys bs = intercalate "  " [keyName k ++ " " ++ hint cmd | Bind k cmd <- bs, visible k]
  where visible FormText = False
        visible _ = True

compact :: Int -> Filing -> [String]
compact i r = [keep issuer, keep ("OFFLINE SAMPLE     " ++ counter i), "{spacer: true}",
  text (paint SelectedLabel ">" ++ " " ++ pad 12 (formCode (form r)) ++ "Filed " ++ filed r),
  text ("  " ++ report r), keep ("  Accession " ++ reference r),
  text ("  Primary   " ++ primaryText r), "{spacer: true}",
  text (keys (take 2 browse ++ [b | b@(Bind _ Begin) <- browse])),
  text (keys [b | b@(Bind _ Quit) <- browse])]
  where keep s = "{keepOnFind: true, text: " ++ quote s ++ "}"

miss :: String
miss = paint Miss "No exact match in this sample."

input :: Bool -> String
input failed = "{input: {label: Form, width: 24, focused: true, value: " ++
               quote (if failed then "q" else "") ++ "}}"

board :: String
board = unlines $
  [ "# Generated from design/Model.hs. Change the Haskell source and regenerate."
  , "title: EDGAR / generated sample", "theme: " ++ theme
  , "viewport: {cols: 80, rows: 16}", "board: {columns: 2, gap: 48}", "states:" ] ++
  concat [normal name i (" " ++ counter i ++ " / " ++ formCode (form r) ++ " ") (detail r) browse
         | (i,(name,r)) <- numbered] ++
  concat [normal (if failed then "noMatch" else "editing") index " Find first exact form "
          [input failed, text (if failed then miss else "Type the form code including any slash.")] findForm
         | failed <- [False,True]] ++
  [ "  - name: wide", "    viewport: {cols: 132, rows: 15}", "    layout:", "      type: vertical"
  , "      children:", "        - *header", "        - type: horizontal", "          id: split"
  , "          flex: 1", "          children:"
  , "            - type: pane", "              id: results", "              width: 68"
  , "              title: " ++ quote (listTitle index)
  , "              border: single", "              padding: [1, 2]", "              content:"
  , "                - *labels", "                - " ++ list False index
  , "            - type: pane", "              id: comparison", "              flex: 1"
  , "              border: single", "              padding: [1, 2]"
  , "              title: " ++ quote (" " ++ report a ++ " ")
  , "              content: " ++ pairContent a b
  , "        - " ++ footer browse
  , "  - name: compact", "    viewport: {cols: 40, rows: 10}", "    layout:"
  , "      type: pane", "      border: none", "      padding: [0, 1]"
  , "      content: &card " ++ array (compact index a)
  , "player:", "  comparisons:", "    " ++ fst pair ++ ": " ++ comparison a b
  , "    " ++ snd pair ++ ": " ++ comparison b a
  , "  compact:" ] ++
  [ "    " ++ name ++ ": " ++ (if i == index then "*card" else array (compact i r))
  | (i,(name,r)) <- numbered ] ++
  [ "  compactFind:", "    - {spacer: true}", "    - " ++ text "Find first exact form", "    - " ++ input False
  , "    - {id: hint, text: 'Type a form code.'}"
  , "    - " ++ text (keys [bnd | bnd@(Bind _ cmd) <- findForm, primaryKey cmd])
  , "    - " ++ text (keys [bnd | bnd@(Bind _ Cancel) <- findForm])
  , "  miss: " ++ quote miss ]
  where
    primaryKey :: Command Find -> Bool
    primaryKey Submit = True
    primaryKey Erase = True
    primaryKey _ = False
    numbered = zip [0..] sample
    row n = case [(i,r) | (i,(name,r)) <- numbered, name == n] of
      [found] -> found
      _ -> error "Invalid comparison ID"
    (index,a) = row (fst pair)
    (_,b) = row (snd pair)
    rows = array (map (quote . columnLine . Just . snd) sample)
    list first i = "{list: {selected_index: " ++ show i ++ ", cursor: '> ', items: " ++
                   (if first then "&rows " ++ rows else "*rows") ++ "}}"
    footer :: [Binding m] -> String
    footer bs = "{type: bar, id: keys, height: 1, left: " ++ quote (" " ++ keys bs) ++ "}"
    normal :: String -> Int -> String -> [String] -> [Binding m] -> [String]
    normal name i title body bindings =
      [ "  - name: " ++ name, "    layout:", "      type: vertical", "      children:"
      , "        - " ++ (if first then "&header {type: bar, height: 1, left: " ++
          quote (" " ++ issuer) ++ ", right: 'OFFLINE SAMPLE '}" else "*header")
      , "        - type: pane", "          id: rows", "          height: 8", "          border: none"
      , "          padding: [1, 2]", "          content:"
      , "            - " ++ (if first then "&labels " ++ text ("  " ++ columnLine Nothing) else "*labels")
      , "            - " ++ list first i
      , "        - type: pane", "          id: detail", "          flex: 1", "          border: single"
      , "          padding: [0, 1]", "          title: " ++ quote title
      , "          content: " ++ array body, "        - " ++ footer bindings ]
      where first = name == fst firstRecord
