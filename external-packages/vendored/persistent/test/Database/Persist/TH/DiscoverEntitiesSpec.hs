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

module Database.Persist.TH.DiscoverEntitiesSpec where

import Data.String (fromString)
import Prelude (fromInteger)

import Data.Function (id, ($))
import Control.Applicative (Applicative(pure))
import Data.String (String)
import System.IO (IO)

import TemplateTestImports

mkPersist
    sqlSettings
    [persistLowerCase|

User
    name    String
    age     Int

Dog
    user    UserId
    name    String

Cat
    enemy   DogId
    name    String

|]

pass :: IO ()
pass = pure ()

asIO :: IO a -> IO a
asIO = id

$(pure [])

spec :: Spec
spec = describe "DiscoverEntitiesSpec" $ do
    let
        entities = $(discoverEntities)
    it "should have all three entities" $ do
        entities
            `shouldMatchList` [ entityDef $ Proxy @User
                              , entityDef $ Proxy @Dog
                              , entityDef $ Proxy @Cat
                              ]
