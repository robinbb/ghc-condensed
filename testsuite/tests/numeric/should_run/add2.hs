
{-# LANGUAGE MagicHash, UnboxedTuples #-}

import Control.Monad ((>>))
import Prelude (fromInteger)
import Data.List ((++))
import Data.Bounded (Bounded(maxBound))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Integer, Num((+)), fromIntegral)
import GHC.Exts
import GHC.Word
import Data.Bits

main :: IO ()
main = do f 5 6
          f maxBound 23
          f maxBound maxBound

f :: Word -> Word -> IO ()
f wx@(W# x) wy@(W# y)
    = do putStrLn "-----"
         putStrLn ("Doing " ++ show wx ++ " + " ++ show wy)
         case x `plusWord2#` y of
             (# h, l #) ->
                 do let wh = W# h
                        wl = W# l
                        r = shiftL (fromIntegral wh) (bitSize wh)
                          + fromIntegral wl
                    putStrLn ("High: " ++ show wh)
                    putStrLn ("Low: " ++ show wl)
                    putStrLn ("Result: " ++ show (r :: Integer))

