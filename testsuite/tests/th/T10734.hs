{-# LANGUAGE TemplateHaskell #-}
module Main where

import Control.Monad ((>>))

import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>=)))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

main :: IO ()
main = do
  pprint <$> runQ [| do { let { }; return (); } |]             >>= putStrLn
  pprint <$> runQ [| do { let { x = 5 }; return x; } |]        >>= putStrLn
  pprint <$> runQ [| do { let { x = 5; _y = 3 }; return x; } |] >>= putStrLn
