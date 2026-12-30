{-# LANGUAGE FlexibleInstances, GADTs, TypeOperators #-}
module Main where

import Control.Monad (unless)
import Data.Char (isAscii, isAlphaNum)
import Data.List (nub, sort)
import GHC.Generics (Generic(from), M1(..), D, C, S, Selector(selName), (:*:)(..))
import System.Environment (getArgs)
import System.Exit (die)
import Domain
import Model
import Interaction (chart, manual, keyName)
import Studio (board, fieldName)
import Bindings (bindingsJSON)

-- Generic inspection of a single record product. No values are displayed
-- simply because their labels were discovered.
class Labels f where labels :: f p -> [String]
instance Labels f => Labels (M1 D meta f) where labels = labels . unM1
instance Labels f => Labels (M1 C meta f) where labels = labels . unM1
instance (Labels a, Labels b) => Labels (a :*: b) where
  labels (a :*: b) = labels a ++ labels b
instance Selector meta => Labels (M1 S meta f) where labels f = [selName f]

check :: Bool -> String -> IO ()
check ok msg = unless ok (die msg)

unique :: Eq a => [a] -> Bool
unique xs = length xs == length (nub xs)

checkKeys :: [Binding mode] -> IO ()
checkKeys bs = do
  check (unique [keyName k | Bind k _ <- bs]) "Duplicate key in one mode"
  check (all valid [k | Bind k _ <- bs]) "Unsupported key"
  where
    valid (Literal c) = isAscii c && (isAlphaNum c || c `elem` "/?-")
    valid (Named k) = k `elem` words "Up Down Home End Enter Esc Backspace"
    valid FormText = True

validate :: IO ()
validate = do
  check (not (null sample) && length sample <= 5) "Fixture must fit the board"
  let names = map fst sample
      inventory = labels (from (snd firstRecord))
      reserved = words "browse find editing noMatch closed returnRow compact wide"
  check (all (\n -> not (null n) && all (`elem` ['a'..'z']) n) names &&
         unique (names ++ reserved)) "Invalid or duplicate fixture ID"
  check (unique (map (accession . snd) sample)) "Duplicate accession"
  check (sort inventory == sort (map fieldName (document:summary)))
        ("Review the field policy for " ++ show inventory)
  case (lookup (fst pair) sample, lookup (snd pair) sample) of
    (Just a,Just b) -> check (form a == Annual && form b == Amendment &&
                              reportingDate a == reportingDate b) "Invalid comparison"
    _ -> die "Unknown comparison row"
  checkKeys browse
  checkKeys findForm
  putStrLn ("Reviewed record fields: " ++ unwords inventory)

main :: IO ()
main = do
  args <- getArgs
  out <- case args of
    [dir] -> pure (dir ++ "/")
    _ -> die "Usage: Generate.hs OUTPUT_DIRECTORY"
  validate
  writeFile (out ++ "filings.tui.yaml") board
  writeFile (out ++ "filings.scxml") chart
  writeFile (out ++ "guide.md") manual
  writeFile (out ++ "bindings.json") bindingsJSON
