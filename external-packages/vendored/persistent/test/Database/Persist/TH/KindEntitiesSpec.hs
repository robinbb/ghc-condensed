{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE UndecidableInstances #-}

module Database.Persist.TH.KindEntitiesSpec where

import Data.String (fromString)
import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Function (($))
import Data.String (String)

import Database.Persist.TH.KindEntitiesSpecImports
import TemplateTestImports

mkPersist
    sqlSettings
    [persistLowerCase|

Customer
    name    String
    age     Int

CustomerTransfer
    customerId CustomerId
    moneyAmount (MoneyAmount 'CustomerOwned 'Debit)
|]

spec :: Spec
spec = describe "KindEntities" $ do
    it "should support DataKinds in entity definition" $ do
        let
            _mkTransfer
                :: CustomerId -> MoneyAmount 'CustomerOwned 'Debit -> CustomerTransfer
            _mkTransfer = CustomerTransfer
            _getAmount :: CustomerTransfer -> MoneyAmount 'CustomerOwned 'Debit
            _getAmount = customerTransferMoneyAmount
        compiles

compiles :: Expectation
compiles = True `shouldBe` True
