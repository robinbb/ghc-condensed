{-# LANGUAGE PatternSynonyms #-}
module Main where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Text.Show (Show)
import System.IO (print)
import Prelude (error)

pattern ReqNoProv :: Show a => a -> Maybe a
pattern ReqNoProv{j} = Just j

data A = A deriving Show

p1 = Just True

-- The record update in 'p6' is desugared to the following, as per #18802:
-- p6 = case p1 of ReqNoProv x -> ReqNoProv A
-- (Details of this desugaring can be found in Note [Record Updates] in Tc.Gen.Expr)
-- The match before it makes the update total: ReqNoProv does not cover
-- Nothing, and a record update that may fail is an error in this compiler.

p6 = case p1 of
  r@ReqNoProv{} -> r {j = A}
  _ -> error "p6: Nothing"

main = print p6
