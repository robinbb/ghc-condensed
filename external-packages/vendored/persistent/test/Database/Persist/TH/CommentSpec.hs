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
{-# OPTIONS_GHC -haddock #-}

module Database.Persist.TH.CommentSpec
    ( CommentModel (..)
    , spec
    ) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Data.List (map)
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Data.Function (id, ($))
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq)
import Data.String (String)
import Data.Monoid (Monoid(mconcat))
import Text.Show (Show)
import System.IO (IO)

import TemplateTestImports

import Database.Persist.EntityDef.Internal (EntityDef (..))
import Database.Persist.FieldDef.Internal (FieldDef (..))

mkPersist
    (sqlSettings{mpsEntityHaddocks = True})
    [persistLowerCase|

-- | Doc comments work.
-- | Has multiple lines.
CommentModel
    -- | First line of comment on column.
    -- | Second line of comment on column.
    name String

    deriving Eq Show

|]

pass :: IO ()
pass = pure ()

asIO :: IO a -> IO a
asIO = id

spec :: Spec
spec = describe "CommentSpec" $ do
    let
        ed =
            entityDef (Proxy @CommentModel)
    it "has entity comments" $ do
        entityComments ed
            `shouldBe` do
                Just $
                    mconcat
                        [ "Doc comments work.\n"
                        , "Has multiple lines.\n"
                        ]

    describe "fieldComments" $ do
        let
            [nameComments] =
                map fieldComments $ entityFields ed
        it "has the right name comments" $ do
            nameComments
                `shouldBe` do
                    Just $
                        mconcat
                            [ "First line of comment on column.\n"
                            , "Second line of comment on column.\n"
                            ]
