module Main (main) where

import Control.Monad ((>>=))

import Data.Bool (Bool(False, True))
import Data.Function (($))
import Data.Functor (Functor((<$)))
import Control.Monad (Monad((>>)))
import Control.Applicative (Applicative(pure))
import System.IO (IO, putStrLn)

import Data.IORef (newIORef, readIORef, writeIORef)
import Control.Exception (evaluate)
import GHC.Exts (noinline)

newtype Tricky = TrickyCon { unTrickyCon :: IO Tricky }

main :: IO ()
main = do
  ref <- newIORef False
  let
    tricky :: Tricky
    tricky = TrickyCon $ do
      putStrLn "tricky call"
      v <- readIORef ref
      case v of
        False -> writeIORef ref True >> evaluate (noinline tricky)
        True  -> putStrLn "this shouldn't be printed" >> pure tricky
  () <$ unTrickyCon tricky
