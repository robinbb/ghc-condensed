{-# LANGUAGE StandaloneDeriving, DeriveGeneric, GADTs#-}

module T7422 where

import Data.Int (Int)
import Data.String (String)

import GHC.Generics

type CellId = Int
type Ident = String
type LabelName = String

data ExprTag = TagAst | TagEval

data Expr (tag :: ExprTag) where
  Var :: Ident -> Expr tag
  Label :: LabelName -> Expr tag -> Expr tag

deriving instance Generic (Expr a)
