{-# LANGUAGE TemplateHaskell #-}
module A where

import Prelude

import B

main = $(b)
