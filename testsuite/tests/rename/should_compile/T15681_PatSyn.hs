
{-# LANGUAGE PatternSynonyms #-}

module T15681_PatSyn where

import Prelude

import Data.Functor.Identity

pattern U :: ()
pattern U = ()

foo :: Identity Char
foo = do
  U <- return ()
  return 'c'
