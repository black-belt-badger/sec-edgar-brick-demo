module Main (main) where

import Browser
import Control.Monad (foldM, forM_, unless)
import Data.Aeson (eitherDecodeFileStrict')
import qualified Data.Map.Strict as Map
import System.Exit (die)

main :: IO ()
main = do
  traces <- eitherDecodeFileStrict' "docs/mockups/traces.json" >>= either die pure
  forM_ (Map.toList (traces :: Map.Map String [[String]])) $ \(name, steps) -> do
    _ <- foldM (checkStep name) initial steps
    putStrLn ("PASS " ++ name ++ " (" ++ show (length steps) ++ " keys)")
  let editing = press initial "/"
  unless (paste initial "q/" == initial &&
          mode (paste editing "8-\nκ!k") == Editing "8-k" &&
          mode (paste editing (replicate 21 'A')) == Editing (replicate 20 'A'))
    (die "Bracketed paste or form input limit differs from the reference")

checkStep :: String -> Browser -> [String] -> IO Browser
checkStep name before step = case step of
  [key, leaf] -> verify key leaf ""
  [key, leaf, query] -> verify key leaf query
  _ -> die ("Invalid trace step: " ++ show step)
  where
    verify key leaf query = do
      let after = press before key
          selected = fst (selectedRow after)
          (actual, draft) = case mode after of
            Browsing -> (selected, "")
            Editing q -> ("editing", q)
            NoMatch q -> ("noMatch", q)
            Closed -> ("closed", "")
          expectedSelection = if leaf `elem` ["editing","noMatch","closed"]
                              then fst (selectedRow before) else leaf
      unless ((actual, draft, selected) == (leaf, query, expectedSelection)) $
        die (name ++ " / " ++ key ++ ": " ++ show after ++ ", expected " ++ show (leaf, query, expectedSelection))
      pure after
