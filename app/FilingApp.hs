module FilingApp (runBrowser) where

import Brick
import Brick.Widgets.Border (borderWithLabel)
import qualified Data.ByteString.Char8 as Bytes
import Data.List (intercalate)
import qualified TUI.Mockup.Brick as Terminal
import qualified Graphics.Vty as V
import Browser
import Domain
import Model
import qualified Studio as S

type View = Widget ()

runBrowser :: IO ()
runBrowser = Terminal.runTerminal terminal initial
  where
    terminal = Terminal.Terminal
      { Terminal.minimumSize = (40,10)
      , Terminal.colors = Terminal.tokyoNight
          [(attrName (ink SelectedLabel), fg (Terminal.rgb 122 162 247)),
           (attrName (ink Miss), fg (Terminal.rgb 247 118 142)),
           (attrName (ink Unavailable), fg (Terminal.rgb 224 175 104))]
      , Terminal.drawScreen = draw
      , Terminal.onInput = handle
      }

handle :: Terminal.Input -> Browser -> Maybe Browser
handle (Terminal.Paste bytes) s = Just (paste s (Bytes.unpack bytes))
handle (Terminal.KeyPress k) s =
  let next = maybe s (press s) (physical k)
  in if mode next == Closed then Nothing else Just next

physical :: V.Key -> Maybe String
physical (V.KChar c) = Just [c]
physical k = lookup k [(V.KUp,"up"), (V.KDown,"down"), (V.KHome,"home"), (V.KEnd,"end"),
                       (V.KEnter,"enter"), (V.KBS,"backspace"), (V.KEsc,"escape")]

draw :: (Int, Int) -> Browser -> View
draw size s
  | wide = full (hBox [hLimit 68 (borderWithLabel (str (S.listTitle i)) rows), panel])
  | standard = full (vBox [rows, panel])
  | otherwise = vBox $ [str issuer, str ("OFFLINE SAMPLE   " ++ count)] ++ compact
  where
    wide = Terminal.fits size (132,15)
    standard = Terminal.fits size (80,16)
    i = selectedIndex s
    (name, row) = selectedRow s
    count = S.counter i
    full body = vBox [hBox [str issuer, padLeft Max (str "OFFLINE SAMPLE")], padBottom Max body, footer]
    rows = vBox $ str ("  " ++ S.columnLine Nothing) :
      [ if j == i then accent ("> " ++ S.columnLine (Just r))
        else str ("  " ++ S.columnLine (Just r))
      | (j,(_,r)) <- zip [0..] sample ]
    accent = withAttr (attrName (ink SelectedLabel)) . str
    primaryLine r = (if primary r == Nothing then withAttr (attrName (ink Unavailable)) else id)
      (str ("Primary   " ++ S.value r document))
    details r = [str (S.report r), str ("Accession " ++ S.reference r), primaryLine r]
    title = count ++ "   /   " ++ S.formTitle (form row)
    paired = lookup name [pair, (snd pair, fst pair)] >>= (`lookup` sample)
    panel = case mode s of
      Browsing | wide, Just other <- paired -> box (S.comparisonTitle row) $
        entry "Selected" row ++ entry "Same period" other ++ [str "The sample does not say what changed."]
      Browsing -> box title (str (formCode (form row) ++ "   Filed " ++ filed row) : details row)
      _ -> box "Find first exact form" field
    entry label r = [str (label ++ "   " ++ formCode (form r) ++ "   Filed " ++ filed r),
                     str ("Accession " ++ S.reference r), primaryLine r]
    box label = borderWithLabel (str label) . padLeftRight 1 . vBox
    footer = str $ case mode s of
      Browsing -> S.keys browse
      _ -> S.keys findForm
    field = case mode s of
      NoMatch q -> [input q, withAttr (attrName (ink Miss)) (str "No exact match in this sample.")]
      Editing q -> [input q, str (S.formExamples ++ if wide || standard then " The list stays in filing order." else "")]
      _ -> []
    input q = str ("Form  " ++ q ++ "│")
    compact = case mode s of
      Browsing -> [accent ("> " ++ formCode (form row) ++ "   Filed " ++ filed row)] ++
        details row ++ compactKeys browse
      _ -> [str ("Accession " ++ S.reference row), str "Find first exact form"] ++ field ++ compactKeys findForm

-- Wrap complete bindings so the compact footer never cuts a key away from its action.
compactKeys :: [Binding m] -> [View]
compactKeys bindings = map (str . intercalate "  ") (pack [] labels)
  where
    labels = filter (not . null) [S.keys [b] | b <- bindings]
    pack line [] = [line | not (null line)]
    pack line (x:xs)
      | length (intercalate "  " (line ++ [x])) > 40 = line : pack [x] xs
      | otherwise = pack (line ++ [x]) xs
