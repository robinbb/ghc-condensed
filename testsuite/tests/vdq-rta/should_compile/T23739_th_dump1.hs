{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TemplateHaskell #-}

module T23739_th_dump1 where

import Prelude (Double, Integer, Num(fromInteger))

$([d| f :: Integer -> forall a -> Num a => a
      f n t = fromInteger n :: t
    |])

$([d| x = 42 `f` Double
      n = f 42 Integer
    |])