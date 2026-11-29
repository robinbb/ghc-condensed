{-# LANGUAGE TemplateHaskell #-}
module C where

import System.IO (print)

import D

c = print $(d)
