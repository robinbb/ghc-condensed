{-# LANGUAGE MagicHash #-}
import Prelude (fromInteger)
import Data.List (map)
import Data.Function (($))
import Data.Bounded (Bounded(maxBound, minBound))
import System.IO (print)
import GHC.Exts

main = print $ map f [1,256,65536,minBound,maxBound]

f (I# x#) =
      [ I# (narrow8Int#  (narrow16Int# x#))
      , I# (narrow8Int#  (narrow32Int# x#))
      , I# (narrow16Int# (narrow8Int#  x#))
      , I# (narrow16Int# (narrow32Int# x#))
      , I# (narrow32Int# (narrow8Int#  x#))
      , I# (narrow32Int# (narrow16Int# x#))]
