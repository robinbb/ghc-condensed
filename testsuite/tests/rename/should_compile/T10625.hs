{-# OPTIONS_GHC -Wall #-}

module T10625 where

data Ex a = forall a. Ex a
