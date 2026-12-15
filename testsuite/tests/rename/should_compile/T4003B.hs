{-# LANGUAGE Haskell2010 #-}

module T4003B where

import {-# SOURCE #-} T4003A (HsExpr)

import Data.Data

data HsLit = HsChar
  deriving (Data)

data HsOverLit id
  = OverLit (HsExpr id)
  deriving (Data)

data OverLitVal = HsIntegral
  deriving (Data)

