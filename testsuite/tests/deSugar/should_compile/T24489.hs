module A where

import Prelude

data Term where
  BinaryTerm :: {-# UNPACK #-} !Bool -> tag -> Term

f :: Term -> String
f (BinaryTerm _ _) = "hello"
