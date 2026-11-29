{-# LANGUAGE TemplateHaskell #-}
module A where

import System.IO (print)

import B

a = print $(b)
