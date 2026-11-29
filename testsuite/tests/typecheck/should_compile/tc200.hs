{-# OPTIONS_GHC -w #-}

-- A nasty case that crashed GHC 6.4 with a Lint error; 
-- see Note [Multiple instantiation] in GHC.Tc.Gen.Expr

module ShouldCompile where

import Data.Eq (Eq)
import Data.Int (Int)

class C a where
  foo :: Eq b => b -> a -> Int
  baz :: Eq a => Int -> a -> Int

instance C Int where
  baz = foo
