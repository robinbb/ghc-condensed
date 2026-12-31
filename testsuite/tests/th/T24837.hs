{-# LANGUAGE TemplateHaskell #-}
module T24837 where

import Prelude

$([d| f ((x :: Bool) :: Bool) = x |])
