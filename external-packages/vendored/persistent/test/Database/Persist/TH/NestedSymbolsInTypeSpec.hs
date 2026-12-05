{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE UndecidableInstances #-}

module Database.Persist.TH.NestedSymbolsInTypeSpec where

import Control.Monad ((>>))
import Data.String (fromString)
import Prelude (fromInteger)

import Data.Maybe (Maybe)
import Data.Bool (Bool(True))
import Data.Function (($))

import Data.Map
import Database.Persist.TH.NestedSymbolsInTypeSpecImports
import TemplateTestImports

mkPersist
    sqlSettings
    [persistLowerCase|
PathEntitySimple
    readOnly  (Maybe (SomePath ReadOnly))

PathEntityNested
    paths  (Maybe (Map Text [SomePath ReadWrite]))
|]

spec :: Spec
spec = describe "NestedSymbolsInType" $ do
    it "should support nested parens" $ do
        let
            _mkPathEntitySimple :: Maybe (SomePath ReadOnly) -> PathEntitySimple
            _mkPathEntitySimple = PathEntitySimple
            _pathEntitySimpleReadOnly' :: PathEntitySimple -> Maybe (SomePath ReadOnly)
            _pathEntitySimpleReadOnly' = pathEntitySimpleReadOnly
        compiles

    it "should support deeply nested parens + square brackets" $ do
        let
            _mkPathEntityNested :: Maybe (Map Text [SomePath ReadWrite]) -> PathEntityNested
            _mkPathEntityNested = PathEntityNested
            _pathEntityNestedPaths'
                :: PathEntityNested -> Maybe (Map Text [SomePath ReadWrite])
            _pathEntityNestedPaths' = pathEntityNestedPaths
        compiles

compiles :: Expectation
compiles = True `shouldBe` True
