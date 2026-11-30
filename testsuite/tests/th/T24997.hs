{-# LANGUAGE Haskell2010, TemplateHaskell, UnboxedSums #-}

import Control.Monad ((>>))
import Data.Bool (Bool)
import Data.Char (Char)
import Data.Function ((.))
import Control.Monad (Monad((>>=)))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (putStrLn)
import Language.Haskell.TH (runQ, Type (UnboxedSumT, UnboxedTupleT))
import Language.Haskell.TH.Ppr (pprint)

main = do
  runQ [t| (# Int | Char | Bool #) |] >>= putStrLn . pprint
  runQ [t| (# Int, Char, Bool #) |] >>= putStrLn . pprint
  runQ [t| $(pure (UnboxedTupleT 3)) Int Char |] >>= putStrLn . pprint
  runQ [t| $(pure (UnboxedSumT 3)) Int Char |] >>= putStrLn . pprint
