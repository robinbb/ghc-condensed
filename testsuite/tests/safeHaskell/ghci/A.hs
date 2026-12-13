{-# LANGUAGE Trustworthy #-}
module A (a, unsafe) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.IO.Unsafe

a :: Int
a = 1

unsafe = unsafePerformIO

