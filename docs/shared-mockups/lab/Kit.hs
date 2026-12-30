module Kit where

import Data.List (intercalate, nub)
import System.Environment (getArgs)
import System.Exit (die)

-- The application still chooses its keys, mode index and action GADT.
data BindingOf key cmd mode = Bind key (cmd mode)

unique :: Eq a => [a] -> Bool
unique xs = length xs == length (nub xs)

keysOf :: [BindingOf key cmd mode] -> [key]
keysOf bs = [k | Bind k _ <- bs]

generate :: String -> IO () -> String -> String -> String -> IO ()
generate stem validate board chart manual = do
  args <- getArgs
  out <- case args of
    [dir] -> pure (dir ++ "/")
    _ -> die "Usage: Generate.hs OUTPUT_DIRECTORY"
  validate
  writeFile (out ++ stem ++ ".tui.yaml") board
  writeFile (out ++ stem ++ ".scxml") chart
  writeFile (out ++ "guide.md") manual

-- Only single-line, trusted Studio markup. This is not a YAML serializer.
quote, text :: String -> String
quote s = "'" ++ concatMap (\c -> if c == '\'' then "''" else [c]) s ++ "'"
text s = "{text: " ++ quote s ++ "}"

mark :: String -> String -> String
mark color s = "[fg:" ++ color ++ "]" ++ s ++ "[/fg]"

viewport :: (Int, Int) -> String
viewport (cols, rows) = "viewport: {cols: " ++ show cols ++ ", rows: " ++ show rows ++ "}"

canvas :: String -> String -> String -> (Int, Int) -> Int -> [String] -> String
canvas comment title theme size cols body = unlines $
  ["# " ++ comment, "title: " ++ title, "theme: " ++ theme, viewport size,
   "board: {columns: " ++ show cols ++ ", gap: 48}", "states:"] ++ body

vertical :: String -> Maybe (Int, Int) -> [String] -> [String]
vertical name size body = ["  - name: " ++ name] ++
  maybe [] (\s -> ["    " ++ viewport s]) size ++
  ["    layout:", "      type: vertical", "      children:"] ++ body

-- Raw guards and effects are still author-supplied ECMAScript.
xml :: String -> String
xml = concatMap escape
  where
    escape '&' = "&amp;"
    escape '<' = "&lt;"
    escape '"' = "&quot;"
    escape c = [c]

scxml :: String -> String -> String -> [String] -> String
scxml comment initial final body = unlines $
  [ "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
  , "<!-- " ++ comment ++ " -->"
  , "<scxml xmlns=\"http://www.w3.org/2005/07/scxml\" version=\"1.0\" datamodel=\"ecmascript\" initial=\"" ++ xml initial ++ "\">"
  ] ++ body ++ ["  <final id=\"" ++ xml final ++ "\"/>", "</scxml>"]

datum, assign :: String -> String -> String
datum key expr = "<data id=\"" ++ xml key ++ "\" expr=\"" ++ xml expr ++ "\"/>"
assign var expr = "<assign location=\"" ++ xml var ++ "\" expr=\"" ++ xml expr ++ "\"/>"

data Kind = Internal | External

edge :: String -> [String] -> Kind -> String -> Maybe String -> String
edge event guards kind dest effects =
  "<transition event=\"" ++ xml event ++ "\"" ++ condition ++ scope ++ " target=\"" ++ xml dest ++ "\"" ++
  maybe "/>" (\body -> ">" ++ body ++ "</transition>") effects
  where
    condition = case guards of
      [] -> ""
      _ -> " cond=\"" ++ xml (intercalate " && " guards) ++ "\""
    scope = case kind of Internal -> " type=\"internal\""; External -> ""
