{-# LANGUAGE Strict #-}
module DsStrictWarn where

import Prelude

-- the non-exhaustive pattern match is an error
w :: String -> String
w x = let (_:_) = x in "1"
