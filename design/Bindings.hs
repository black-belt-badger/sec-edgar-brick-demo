module Bindings (bindingsJSON) where

import Interaction (eventName, rowBindings)
import TUI.Mockup.Manifest
import Model
import Studio (listTitle)

keys :: [Binding mode] -> [KeySpec]
keys bs = [KeySpec (physical k) (eventName k) (payload k) | Bind k _ <- bs]
  where
    physical (Literal c) = [c]
    physical FormText = "text"
    physical k = eventName k
    payload (Named _) = False
    payload _ = True

bindingsJSON :: String
bindingsJSON = manifest "filings" $
  [scene name (keys (rowBindings i)) False | (i,name) <- numbered] ++
  [scene name (keys findForm) True | name <- ["editing", "noMatch"]]
  where
    names = map fst sample
    numbered = zip [0..] names
    titles = map (listTitle . fst) numbered
    scene name controls editing = SceneSpec name controls editing
      [ View "wide" ([Select "results" "selected" names titles, comparison, Copy "keys" name "keys"] ++ field)
      , View name (Select "rows" "selected" names [] : field)
      , View "compact" ([Content "selected" "compact" extra] ++ field ++
          [Label "hint" "miss" | name == "noMatch"]) ]
      where
        field = [Input "query" | editing]
        extra = if editing then Just ("keepOnFind", "compactFind") else Nothing
        comparison
          | name `elem` [fst pair, snd pair] = Pane "comparison" "comparisons" name
          | otherwise = Copy "comparison" name "detail"
