
{-# LANGUAGE ForeignFunctionInterface, MagicHash #-}

-- #1037 

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foreign import ccall foo :: Int -> State# RealWorld
