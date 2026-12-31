{-# LANGUAGE TemplateHaskell #-}
module T22784 where

import Prelude

import Data.Kind

$([d| f :: (Bool :: Type)
      f = True |])
