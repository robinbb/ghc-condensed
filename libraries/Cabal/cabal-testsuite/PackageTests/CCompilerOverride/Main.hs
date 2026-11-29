{-# LANGUAGE ForeignFunctionInterface #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "foo" foo :: Int -> Int

main :: IO ()
main = do
  let x = foo 0
      y = x
  let x = y
  print x
  pure ()
