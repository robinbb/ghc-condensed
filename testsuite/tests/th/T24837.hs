{-# LANGUAGE TemplateHaskell #-}
module T24837 where

import Data.Bool (Bool)

$([d| f ((x :: Bool) :: Bool) = x |])
