{-# LANGUAGE TemplateHaskell #-}
module A where

import Prelude

import B

a = print $(b)
