{-# LANGUAGE TemplateHaskell #-}
module T24837 where

import Data.Bool (Bool)

import Language.Haskell.TH

$([d| f ((x :: Bool) :: Bool) = x |])
