{-# LANGUAGE TemplateHaskell #-}
module T15815B where

import Prelude

import T15815A

mkFoo [t| Int -> Int |]
