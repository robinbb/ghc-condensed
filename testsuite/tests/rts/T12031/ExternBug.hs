-- Copyright (c) 2016, Ryan Scott
-- ExternBug.hs
{-# LANGUAGE ForeignFunctionInterface #-}
module ExternBug (bar) where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "bar"
  bar :: IO ()
