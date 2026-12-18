{-# LANGUAGE UnboxedTuples, MagicHash, BlockArguments #-}

import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.List (length)
import Control.Monad (mapM)
import System.IO (print)
import GHC.Exts
import GHC.Types

doSomething :: Word -> IO Word
doSomething (W# _) = IO \s ->
   case newByteArray# 7096# s of -- we need a large ByteArray#
      (# s', mba #) -> case shrinkMutableByteArray# mba 7020# s' of -- shrunk
            s'' -> case unsafeFreezeByteArray# mba s'' of
               (# s1, ba #) -> (# s1, W# (indexWordArray# ba 18#) #)

main :: IO ()
main = do
   xs <- mapM doSomething [0..300000] -- we need enough elements (to trigger a GC maybe?)
   print (length xs)
