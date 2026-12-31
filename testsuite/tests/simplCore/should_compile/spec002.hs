{-# OPTIONS_GHC -O2 #-}

-- Ths one fooled the rule-matching in GHC.Core.Opt.SpecConstr, and gave a CoreLint error

module Foo where

import Prelude

type Token = (Int, Int, Lex, String)

data Lex = Llbrace

laLayout :: Int -> [Int] -> [Token] -> [Token]

laLayout l (s:ss) (t1@(_, n1, _, _) :
                   t2@(l2, n2, _, _) : ts)
   | n1 < s    = laLayout l2 (n2:s:ss) ts
   | n1 == s   = []   -- Otherwise laLayout is bottom!
   | otherwise = laLayout l ss (t1:t2:ts)
laLayout _ _ _ = error "laLayout: unexpected arguments"

