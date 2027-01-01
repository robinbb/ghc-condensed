{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
module ImpSafe03_A where

import safe Prelude ()
import System.IO.Unsafe () -- so that Trustworthy is the right mark
import safe qualified Data.ByteString.Char8 as BS

s = BS.pack "Hello World"

