{-# LANGUAGE GADTs #-}
module Browser (Browser, Mode(..), initial, selectedIndex, selectedRow, mode, press, paste) where

import Data.Char (isAscii, isAlphaNum, toUpper)
import Data.List (elemIndex)
import Data.Maybe (listToMaybe)
import Domain (Filing)
import Interaction (firstMatches, rowBindings)
import Model
import TUI.Mockup.Binding (physicalName)

data Mode = Browsing | Editing String | NoMatch String | Closed deriving (Eq, Show)
data Browser = Browser { selectedIndex :: Int, mode :: Mode } deriving (Eq, Show)

initial :: Browser
initial = Browser 0 Browsing

selectedRow :: Browser -> (String, Filing)
selectedRow s = sample !! selectedIndex s

press :: Browser -> String -> Browser
press s key = case mode s of
  Browsing -> maybe s (browseAction s) (binding (rowBindings (selectedIndex s)))
  Editing q -> findAction q
  NoMatch q -> findAction q
  Closed -> s
  where
    binding :: [Binding m] -> Maybe (Command m)
    binding bs = listToMaybe [cmd | Bind k cmd <- bs, explicit k]
    explicit FormText = False
    explicit k = physicalName k == key
    findAction q = case binding findForm of
      Just Submit -> case lookup (map toUpper q) firstMatches >>= (`elemIndex` map fst sample) of
        Just i -> Browser i Browsing
        Nothing -> s { mode = NoMatch q }
      Just Cancel -> s { mode = Browsing }
      Just Erase -> s { mode = Editing (take (length q - 1) q) }
      _ -> case key of
        [c] -> appendChar s c
        _ -> s

browseAction :: Browser -> Command Browse -> Browser
browseAction s action = case action of
  Previous -> Browser (selectedIndex s - 1) Browsing
  Next -> Browser (selectedIndex s + 1) Browsing
  First -> initial
  Last -> Browser (length sample - 1) Browsing
  Begin -> s { mode = Editing "" }
  Quit -> s { mode = Closed }

-- Bracketed paste only contributes accepted field characters, never commands.
paste :: Browser -> String -> Browser
paste = foldl' appendChar

appendChar :: Browser -> Char -> Browser
appendChar s c = case mode s of
  Editing q -> append q
  NoMatch q -> append q
  _ -> s
  where
    append q
      | isAscii c && (isAlphaNum c || c `elem` " /-")
      , or [length q < limit | Bind FormText (TypeForm limit) <- findForm] =
          s { mode = Editing (q ++ [c]) }
      | otherwise = s
