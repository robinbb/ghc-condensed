{-# LANGUAGE TemplateHaskell       #-}

module ASCII () where

import Data.Bool (Bool)

import Tree ()
import PatternGenerator

type EP g = Bool

templateFoo ''EP ['A'..'Z']
