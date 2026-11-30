{-# LANGUAGE MagicHash, TemplateHaskell #-}
module Main where

import Control.Monad ((>>))

import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

main :: IO ()
main = do
    putStrLn $([| 'a'#   |] >>= stringE . show)
    putStrLn $([| "abc"# |] >>= stringE . show)
