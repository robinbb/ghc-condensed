module Main where

import Control.Monad ((>>))

import Data.List ((++))
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (putStrLn)

data T = (:=:) {- | (:!=:) -} deriving (Show,Read)

main
 = do  putStrLn ("show (:=:) = " ++ show (:=:))
       putStrLn ("read (show (:=:)) :: T = " ++
                  show (read (show (:=:)) :: T))

