module T26376 where

import Data.Function (const)
import Data.Functor ((<$>))
import Control.Monad (Monad(return))
import System.IO (IO)

import Data.Bifunctor (first)

works x y = first (const x) <$> y

main :: IO ()
main = do
  let _fails x y = first (const x) <$> y
  return ()
