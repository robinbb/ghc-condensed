{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE PartialTypeSignatures #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UndecidableInstances #-}

module Database.Persist.TH.MultiBlockSpec.Model where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import GHC.OverloadedLabels (fromLabel)
import Prelude (fromInteger, fromRational, negate)

import Data.Eq (Eq)
import Text.Show (Show)

import TemplateTestImports

share
    [ mkPersist sqlSettings
    , mkEntityDefList "importDefList"
    ]
    [persistLowerCase|

User
    name Text
    age  Int

    deriving Eq Show

MBDog
    name Text
    Primary name

MBCompositePrimary
    name    Text
    age     Int

    Primary name age

|]
