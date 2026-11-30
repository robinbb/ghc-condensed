{-# LANGUAGE TemplateHaskell #-}
module Main where

import Control.Monad ((>>))

import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import System.IO (IO, putStrLn)

import Data.Proxy
import GHC.Generics
import Language.Haskell.TH

main :: IO ()
main = do
  putStrLn $([t| Proxy  (:*:) |] >>= stringE . pprint)
  putStrLn $([t| Proxy '(:*:) |] >>= stringE . pprint)
  putStrLn $([t| Proxy '(:)   |] >>= stringE . pprint)
