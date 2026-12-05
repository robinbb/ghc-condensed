{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UndecidableInstances #-}

module Database.Persist.TH.RequireOnlyPersistImportSpec where

import Control.Monad ((>>))
import Data.String (fromString)
import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Function (($))
import Data.Eq (Eq)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)

-- This test asserts this is the only import required to define entities
-- See: https://github.com/yesodweb/persistent/pull/1369
import Database.Persist.TH

-- always explicitly import qualified Hspec in the context of this spec
import qualified Test.Hspec as HS

mkPersist
    sqlSettings
    [persistLowerCase|
Plain
    name String
    age  Int
    deriving Show Eq

JsonEncoded json
    name String
    age  Int
    deriving Show Eq
|]

spec :: HS.Spec
spec =
    HS.describe "RequireOnlyPersistImport" $ do
        HS.it "Plain" $ do
            let
                _typeSigPlain :: String -> Int -> Plain
                _typeSigPlain = Plain
            compiles

        HS.it "JsonEncoded" $ do
            let
                _typeSigJsonEncoded :: String -> Int -> JsonEncoded
                _typeSigJsonEncoded = JsonEncoded
            compiles

compiles :: HS.Expectation
compiles = True `HS.shouldBe` True
