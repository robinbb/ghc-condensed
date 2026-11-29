{-# LANGUAGE TemplateHaskell #-}
module Main where

import Data.Function ((.))
import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

data T = T {-# UNPACK #-} !Int !Int Int

$(return [])

main :: IO ()
main = putStrLn $(reifyConStrictness 'T >>= stringE . show)
