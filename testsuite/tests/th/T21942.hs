{-# LANGUAGE LinearTypes, TemplateHaskell #-}

module Main where

import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

main :: IO ()
main = runQ [t| forall a m n. a %(m n) -> a |] >>= putStrLn . pprint
