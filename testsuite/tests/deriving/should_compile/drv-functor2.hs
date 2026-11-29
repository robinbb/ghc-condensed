{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module ShouldCompile where

import Data.Functor (Functor)

-- Deriving Functor should still work with GeneralizedNewtypeDeriving instead of DeriveFunctor

newtype List a = List [a]
  deriving (Functor)

