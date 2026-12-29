module Main (main) where

import System.Environment (getArgs)
import System.Exit (die)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> putStrLn overview
    ["--help"] -> putStrLn overview
    _ -> die usage

usage :: String
usage = "Usage: sec-edgar-brick-demo [--help]"

overview :: String
overview = unlines
  [ "SEC EDGAR Brick demo"
  , "This offline starter will eventually let you follow an offline filing from the list to its details."
  , "For the current filing browser and plain summary, see https://github.com/black-belt-badger/sec-edgar-demo"
  ] ++ usage
