{-# LANGUAGE DataKinds, GADTs, TypeApplications #-}
module Model (module Model, BindingOf(..), PhysicalKey(..)) where

import TUI.Mockup.Binding (BindingOf(..), PhysicalKey(..))

import Data.Proxy (Proxy(..))
import GHC.Records (HasField)
import GHC.TypeLits (KnownSymbol)
import Domain

-- Only these records are synthetic. Names also identify states in the old traces.
sample :: [(String, Filing)]
sample =
  [ ("amendment", Filing Amendment "2025-12-03" annualPeriod
       (Accession "0000000099-25-000018") (Just "amend-2025.htm"))
  , ("original", Filing Annual "2025-11-14" annualPeriod
       (Accession "0000000099-25-000017") (Just "annual-2025.htm"))
  , ("current", Filing Current "2025-11-06" (EventDate "2025-11-05")
       (Accession "0000000099-25-000016") Nothing)
  , ("prior", Filing Annual "2024-11-15" (PeriodEnd "2024-09-30")
       (Accession "0000000099-24-000011") (Just "annual-2024.htm"))
  ]
  where annualPeriod = PeriodEnd "2025-09-30"

issuer, theme :: String
issuer = "EXAMPLE CO    CIK 0000000042"
theme = "tokyo-night"

formCode :: Form -> String
formCode Annual = "10-K"
formCode Amendment = "10-K/A"
formCode Current = "8-K"

dateText :: ReportingDate -> String
dateText (PeriodEnd d) = d
dateText (EventDate d) = d

-- An arbitrary string or a formatter for the wrong field type cannot be used.
data Field r where
  Field :: (KnownSymbol key, HasField key r a)
        => Proxy key -> String -> Int -> (a -> String) -> Field r

summary :: [Field Filing]
summary =
  [ Field (Proxy @"form")          "Form"        10 formCode
  , Field (Proxy @"filed")         "Filed"       14 id
  , Field (Proxy @"reportingDate") "Report date" 14 dateText
  , Field (Proxy @"accession")     "Accession"   20 (\(Accession a) -> a)
  ]

document :: Field Filing
document = Field (Proxy @"primary") "Primary" 27 (maybe "unavailable in this sample" id)

-- A comparison is an authored relationship, independent of list order.
pair :: (String, String)
pair = ("original", "amendment")

data Browse
data Find
data Command mode where
  Previous, Next, First, Last, Begin, Quit :: Command Browse
  TypeForm :: Int -> Command Find
  Submit, Erase, Cancel :: Command Find

type Key = PhysicalKey
type Binding mode = BindingOf Key (Command mode)

browse :: [Binding Browse]
browse = [Bind (Named "Up") Previous, Bind (Named "Down") Next,
          Bind (Named "Home") First, Bind (Named "End") Last,
          Bind (Literal '/') Begin, Bind (Literal 'q') Quit, Bind (Named "Esc") Quit]

findForm :: [Binding Find]
findForm = [Bind FormText (TypeForm 20), Bind (Named "Enter") Submit,
            Bind (Named "Backspace") Erase, Bind (Named "Esc") Cancel]

data Role = Unavailable | Miss | SelectedLabel

ink :: Role -> String
ink Unavailable = "warning"
ink Miss = "error"
ink SelectedLabel = "accent"

firstRecord :: (String, Filing)
firstRecord = case sample of
  first:_ -> first
  [] -> error "Invalid empty fixture"
