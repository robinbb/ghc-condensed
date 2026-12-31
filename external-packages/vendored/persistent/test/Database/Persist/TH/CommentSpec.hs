{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE UndecidableInstances #-}
{-# OPTIONS_GHC -haddock #-}

module Database.Persist.TH.CommentSpec
    ( CommentModel (..)
    , spec
    ) where

import Prelude
import Data.String (fromString)

import TemplateTestImports

import Database.Persist.EntityDef.Internal (EntityDef (..))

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
            nameComments = (\case { [nameComments'] -> nameComments'; _ -> error "ed: unexpected value" }) $
                map fieldComments $ entityFields ed
        it "has the right name comments" $ do
            nameComments
                `shouldBe` do
                    Just $
                        mconcat
                            [ "First line of comment on column.\n"
                            , "Second line of comment on column.\n"
                            ]
