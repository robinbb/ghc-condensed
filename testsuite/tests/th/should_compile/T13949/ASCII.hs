{-# LANGUAGE TemplateHaskell       #-}

module ASCII () where

import Prelude

import Tree ()
import PatternGenerator

type EP g = Bool

templateFoo ''EP ['A'..'Z']
