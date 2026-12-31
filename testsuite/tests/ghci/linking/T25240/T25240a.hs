{-# LANGUAGE TemplateHaskell #-}


module T25240a
  ( foo, func
  ) where


import Prelude

foo :: [a]
foo = []

foreign import ccall "func"
  func :: Int -> Int
