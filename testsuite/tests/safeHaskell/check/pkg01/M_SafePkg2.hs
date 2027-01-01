{-# LANGUAGE Trustworthy #-}
module M_SafePkg2 where

import Prelude  -- prelude-imports: no dump; list the names by hand
import System.IO.Unsafe () -- so that Trustworthy is the right mark

bigInt :: Int
bigInt = 9

