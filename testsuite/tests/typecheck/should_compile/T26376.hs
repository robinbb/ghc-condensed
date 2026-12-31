module T26376 where

import Prelude

import Data.Bifunctor (first)

works x y = first (const x) <$> y

main :: IO ()
main = do
  let _fails x y = first (const x) <$> y
  return ()
