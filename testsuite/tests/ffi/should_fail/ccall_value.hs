
{-# LANGUAGE CApiFFI #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.C

main :: IO ()
main = print i

foreign import ccall "ccall_value_c.h value i" i :: CInt

