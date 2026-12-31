{-# LANGUAGE StandaloneDeriving, TypeOperators, UndecidableInstances #-}
module T3965 where

import Prelude

import Data.Data

data T f e = Inl (f e) deriving (Data, Eq)

newtype Expr f = In (f (Expr f))

deriving instance (Typeable a, Data (a (Expr a))) => Data (Expr a)

data Var e = Var String deriving (Data, Eq)

data Domain e g = Domain
    (Expr (T Var))
    deriving (Data)


