{-# LANGUAGE TemplateHaskell #-}
module C where

import Prelude

import D

c = print $(d)
