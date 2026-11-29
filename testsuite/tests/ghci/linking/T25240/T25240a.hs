{-# LANGUAGE TemplateHaskell #-}


module T25240a
  ( foo, func
  ) where


import Data.Int (Int)

foo :: [a]
foo = []

foreign import ccall "func"
  func :: Int -> Int
