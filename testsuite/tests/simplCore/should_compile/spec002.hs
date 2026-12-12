{-# OPTIONS_GHC -O2 #-}

-- Ths one fooled the rule-matching in GHC.Core.Opt.SpecConstr, and gave a CoreLint error

module Foo where

import Data.Bool (otherwise)
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import Data.String (String)
import Prelude (error)

type Token = (Int, Int, Lex, String)

data Lex = Llbrace

laLayout :: Int -> [Int] -> [Token] -> [Token]

laLayout l (s:ss) (t1@(_, n1, _, _) :
                   t2@(l2, n2, _, _) : ts)
   | n1 < s    = laLayout l2 (n2:s:ss) ts
   | n1 == s   = []   -- Otherwise laLayout is bottom!
   | otherwise = laLayout l ss (t1:t2:ts)
laLayout _ _ _ = error "laLayout: unexpected arguments"

