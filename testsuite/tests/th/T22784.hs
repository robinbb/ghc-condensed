{-# LANGUAGE TemplateHaskell #-}
module T22784 where

import Data.Bool (Bool(True))

import Data.Kind

$([d| f :: (Bool :: Type)
      f = True |])
