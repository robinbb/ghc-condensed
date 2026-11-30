{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}
module TemplateHaskellSplices where

import GHC.Records (getField)

import Prelude

import TemplateHaskellQuasiquotes

$(aDecl)

foo = id $(anExpression2)

pat $(aPattern) = ()

qux = id $$(typedExpr)
