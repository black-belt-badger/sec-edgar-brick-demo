{-# LANGUAGE DeriveGeneric #-}
module Domain where

import GHC.Generics (Generic)

-- An ordinary domain record. It has no renderer, widget or event instances.
newtype Accession = Accession String deriving (Eq, Ord)
data Form = Annual | Amendment | Current deriving Eq
data ReportingDate = PeriodEnd String | EventDate String deriving Eq
data Filing = Filing
  { form :: Form
  , filed :: String
  , reportingDate :: ReportingDate
  , accession :: Accession
  , primary :: Maybe FilePath
  } deriving Generic
