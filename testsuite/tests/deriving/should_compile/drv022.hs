
module ShouldCompile where

data A a b c d e f g h i j = A
  -- Many args

data B a b = B (a b)
  -- Non type-kind args