{-# LANGUAGE Trustworthy #-}
module M_SafePkg8 where

import Prelude ()
import System.IO.Unsafe () -- so that Trustworthy is the right mark
import safe qualified Data.ByteString.Char8 as BS

s = BS.pack "Hello World"

