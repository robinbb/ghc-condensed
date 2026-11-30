{-# LANGUAGE CPP #-}
{-# LANGUAGE TemplateHaskell #-}

module Database.Persist.TH.EntityHaddockSpec (spec) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Data.List (unlines)
import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Control.Monad ((=<<))
import Data.String (String)

import TemplateTestImports

#if MIN_VERSION_template_haskell(2,18,0)
import Database.Persist.TH.CommentSpec (CommentModel (..))
import Language.Haskell.TH (DocLoc (DeclDoc), getDoc)
import Language.Haskell.TH.Syntax (lift)

[d|
    commentModelDoc :: Maybe String
    commentModelDoc = $(lift =<< getDoc (DeclDoc ''CommentModel))

    commentFieldDoc :: Maybe String
    commentFieldDoc = $(lift =<< getDoc (DeclDoc 'commentModelName))
    |]

spec :: Spec
spec = describe "EntityHaddockSpec" $ do
    it "generates entity Haddock" $ do
        let expected = unlines [ "Doc comments work."
                               , "Has multiple lines."
                               ]
        commentModelDoc `shouldBe` Just expected
    it "generates field Haddock" $ do
        let expected = unlines [ "First line of comment on column."
                               , "Second line of comment on column."
                               ]
        commentFieldDoc `shouldBe` Just expected
#else
spec :: Spec
spec = pure ()
#endif
