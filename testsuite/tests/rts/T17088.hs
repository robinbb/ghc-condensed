{-# LANGUAGE BangPatterns  #-}
{-# LANGUAGE MagicHash     #-}
{-# LANGUAGE UnboxedTuples #-}

module Main (main, IBA(..)) where

import Control.Monad ((>>=))
import Prelude (fromInteger, maybe)
import Prelude (error)

import Data.List (map, reverse, take)
import Data.Bool (otherwise)
import Data.Function (($), (.))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.String (String)
import Text.Show (Show(showsPrec))
import System.IO (print)
import Prelude (fromIntegral)

import Data.Word
import GHC.Exts
import GHC.Types
import System.IO.Unsafe
import qualified Data.List.NonEmpty as NE

----------------------------------------------------------------

allocAndFreeze :: Int -> Bytes
allocAndFreeze sz = unsafePerformIO (bytesAllocRet sz)

data Bytes = Bytes (MutableByteArray# RealWorld)
data IBA   = IBA   (ByteArray#)

instance Show Bytes where
    showsPrec p b = showsPrec p (bytesUnpackChars b)

------------------------------------------------------------------------

bytesAllocRet :: Int -> IO Bytes
bytesAllocRet (I# sz) =
  IO $ \s -> case newAlignedPinnedByteArray# sz 8# s of
               (# s', mba #) -> (# s', Bytes mba #)

------------------------------------------------------------------------

bytesEq :: Bytes -> Bytes -> Bool
bytesEq (Bytes m1) (Bytes m2)
    | isTrue# (len /=# len') = False
    | otherwise              = unsafePerformIO $ IO $ \s -> loop 0# s
  where
    !len  = sizeofMutableByteArray# m1
    !len' = sizeofMutableByteArray# m2

    loop i s
      | isTrue# (i ==# len) = (# s, True #)
      | otherwise              =
          case readWord8Array# m1 i s of
            (# s', e1 #) ->
              case readWord8Array# m2 i s' of
                (# s'', e2 #) ->
                  if isTrue# (eqWord8# e1 e2)
                    then loop (i +# 1#) s''
                    else (# s'', False #)


bytesUnpackChars :: Bytes -> String
bytesUnpackChars (Bytes mba)
  | I# (sizeofMutableByteArray# mba) == 0 = []
  | otherwise = unsafePerformIO $ do
      c <- IO $ \s -> case readWord8Array# mba 0# s of
         (# s'', w #) -> (# s'', C# (chr# (word2Int# (word8ToWord# w))) #)
      return [c]

----------------------------------------------------------------

publicKeyStream :: [Bytes]
publicKeyStream
  = take 10000
  $ map (go . fromIntegral) [1::Int ..]
  where
    go :: Word8 -> Bytes
    go _ = allocAndFreeze 1

main :: IO ()
main = do
  let !pubK = maybe (error "head: empty list") NE.head (NE.nonEmpty publicKeyStream)
  let k1 = (\case { (!k1') : _ -> k1'; _ -> error "main: unexpected value" }) $ [ pk
                  | pk <- reverse publicKeyStream
                  , bytesEq pk pubK
                  ]
  print k1
