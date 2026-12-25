{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}

-- | Derived from T11336. The pattern synonym's view cannot fail, so the
-- checker sees through it: the view's result has type @s a@, which the
-- argument pattern fixes to @Proxy a@.
module Bug where

import Data.Function (id)

import Data.Proxy

class Prj s where
  prj :: Proxy a -> s a

instance Prj Proxy where
  prj = id

pattern PProxy :: Prj s => s a -> Proxy a
pattern PProxy s <- (prj -> s)

-- | The first clause is a complete match, so the second is redundant.
--
--
--
fun :: Proxy a -> ()
fun (PProxy Proxy) = ()
fun (PProxy Proxy) = ()
