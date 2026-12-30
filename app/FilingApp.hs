module FilingApp (runBrowser) where

import Brick
import Brick.Widgets.Border (borderWithLabel)
import Control.Monad (unless, when)
import Control.Monad.IO.Class (liftIO)
import qualified Data.ByteString.Char8 as Bytes
import Data.List (intercalate)
import System.Environment (lookupEnv)
import System.Exit (ExitCode(..), exitWith)
import qualified Graphics.Vty as V
import Browser
import Domain
import Model
import qualified Studio as S

data Screen = Screen Browser (Int, Int)
type View = Widget ()

runBrowser :: IO ()
runBrowser = do
  mono <- maybe False (not . null) <$> lookupEnv "NO_COLOR"
  Screen final _ <- defaultMain (app mono) (Screen initial (0, 0))
  -- Normal Browse quit reaches Closed. Ctrl+C can interrupt either mode.
  unless (mode final == Closed) (exitWith (ExitFailure 130))

app :: Bool -> App Screen () ()
app mono = App
  { appDraw = \s -> [draw s]
  , appChooseCursor = neverShowCursor
  , appHandleEvent = handle
  , appStartEvent = do
      out <- V.outputIface <$> getVtyHandle
      size <- liftIO $ V.displayBounds out
      liftIO $ V.setMode out V.BracketedPaste True
      put (Screen initial size)
  , appAttrMap = const $ if mono then attrMap V.defAttr [] else
      attrMap (V.withForeColor V.defAttr (rgb 192 202 245) `V.withBackColor` rgb 26 27 38)
        [(attrName (ink SelectedLabel), fg (rgb 122 162 247)),
         (attrName (ink Miss), fg (rgb 247 118 142)),
         (attrName (ink Unavailable), fg (rgb 224 175 104))]
  }
  where
    rgb :: Int -> Int -> Int -> V.Color
    rgb = V.rgbColor

handle :: BrickEvent () () -> EventM () Screen ()
handle event = do
  Screen s size <- get
  let update next = do
        put (Screen next size)
        when (mode next == Closed) halt
  case event of
    VtyEvent (V.EvResize w h) -> put (Screen s (w,h))
    VtyEvent (V.EvKey (V.KChar 'c') [V.MCtrl]) -> halt
    _ | tooSmall size -> pure ()
    VtyEvent (V.EvPaste bytes) -> update (paste s (Bytes.unpack bytes))
    VtyEvent (V.EvKey k []) -> maybe (pure ()) (update . press s) (physical k)
    _ -> pure ()

physical :: V.Key -> Maybe String
physical (V.KChar c) = Just [c]
physical k = lookup k [(V.KUp,"up"), (V.KDown,"down"), (V.KHome,"home"), (V.KEnd,"end"),
                       (V.KEnter,"enter"), (V.KBS,"backspace"), (V.KEsc,"escape")]

tooSmall :: (Int, Int) -> Bool
tooSmall (w,h) = w < 40 || h < 10

draw :: Screen -> View
draw (Screen s size@(w,h))
  | tooSmall size = str "Resize to 40x10\nCtrl+C exits"
  | wide = full (hBox [hLimit 68 (borderWithLabel (str (S.listTitle i)) rows), panel])
  | standard = full (vBox [rows, panel])
  | otherwise = vBox $ [str issuer, str ("OFFLINE SAMPLE   " ++ count)] ++ compact
  where
    wide = w >= 132 && h >= 15
    standard = w >= 80 && h >= 16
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
