module T25473A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Wasm.Prim

type BinOp a = a -> a -> a

foreign import javascript "wrapper"
  mkJSBinOp :: BinOp Int -> IO JSVal
