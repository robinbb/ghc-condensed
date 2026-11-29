{-# LANGUAGE EmptyDataDecls #-}

-- #3572

module Main where

import Data.Function ((.))
import Control.Monad ((=<<))
import System.IO (putStrLn)

import Language.Haskell.TH
import Language.Haskell.TH.Ppr

main = putStrLn . pprint =<< runQ [d| data Void |]
