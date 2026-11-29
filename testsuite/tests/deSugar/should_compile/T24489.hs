{-# LANGUAGE GADTs #-}
module A where

import Data.Bool (Bool)
import Data.String (String)

data Term where
  BinaryTerm :: {-# UNPACK #-} !Bool -> tag -> Term

f :: Term -> String
f (BinaryTerm _ _) = "hello"
