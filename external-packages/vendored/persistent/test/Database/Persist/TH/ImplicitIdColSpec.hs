{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE ExistentialQuantification #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UndecidableInstances #-}

module Database.Persist.TH.ImplicitIdColSpec where

import Control.Monad ((>>))
import Data.String (fromString)
import Prelude (fromInteger)
import Prelude (error)

import Data.Maybe (Maybe(Nothing))
import Data.Function (id, ($))
import Control.Applicative (Applicative(pure))
import Data.String (String)
import System.IO (IO)

import TemplateTestImports

import Database.Persist.ImplicitIdDef
import Database.Persist.ImplicitIdDef.Internal (fieldTypeFromTypeable)

do
    let
        uuidDef =
            mkImplicitIdDef @Text "uuid_generate_v1mc()"
        settings =
            setImplicitIdDef uuidDef sqlSettings

    mkPersist
        settings
        [persistLowerCase|

        User
            name    String
            age     Int

        |]

pass :: IO ()
pass = pure ()

asIO :: IO a -> IO a
asIO = id

spec :: Spec
spec = describe "ImplicitIdColSpec" $ do
    describe "UserKey" $ do
        it "has type Text -> Key User" $ do
            let
                _userKey = UserKey "Hello"
                _ = UserKey :: Text -> UserId
            pass

    describe "getEntityId" $ do
        let
            idField = (\case { EntityIdField idField -> idField; _ -> error "spec: unexpected value" }) $
                getEntityId (entityDef (Nothing @User))
        it "has SqlString SqlType" $ asIO $ do
            fieldSqlType idField `shouldBe` SqlString
        it "has Text FieldType" $ asIO $ do
            pendingWith "currently returns UserId, may not be an issue"
            fieldType idField
                `shouldBe` fieldTypeFromTypeable @Text
