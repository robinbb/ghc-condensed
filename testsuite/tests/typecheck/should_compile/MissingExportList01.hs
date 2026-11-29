{-# OPTIONS_GHC -Werror -fwarn-missing-export-lists #-}
module ShouldCompile (foo) where

import Data.String (String)

foo :: String
foo = "foo"
