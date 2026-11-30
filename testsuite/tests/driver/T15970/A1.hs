-- {-# OPTIONS_GHC -fno-full-laziness #-}
module A (toTypedData, toTypedDataNoDef) where

import Control.Monad ((>>))

import Data.List (length)
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Data.String (String)
import System.IO (IO, putStrLn)

toTypedData :: String -> IO Int
toTypedData s = wrapPrint "yoyo" $ toTypedDataNoDef s

wrapPrint :: String -> IO Int -> IO Int
wrapPrint s act = do
    putStrLn s
    act

toTypedDataNoDef  :: String -> IO Int
toTypedDataNoDef s = return $ length s
