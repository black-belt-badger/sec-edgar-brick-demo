module Main (main) where

import FilingApp (runBrowser)
import System.Environment (getArgs)
import System.Exit (die)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> putStrLn overview
    ["--browse"] -> runBrowser
    ["--help"] -> putStrLn overview
    _ -> die usage

usage :: String
usage = "Usage: sec-edgar-brick-demo [--help | --browse]"

overview :: String
overview = unlines
  [ "SEC EDGAR Brick demo"
  , "Use --browse to explore four offline sample filings. Press / to find a form."
  , "For the current filing browser and plain summary, see https://github.com/black-belt-badger/sec-edgar-demo"
  ] ++ usage
