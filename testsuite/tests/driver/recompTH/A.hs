{-# LANGUAGE TemplateHaskell #-}
module A where

import Prelude (fromInteger)

import B

main = $(b)
