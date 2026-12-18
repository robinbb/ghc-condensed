{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TypeAbstractions #-}

module T23738_fail_pun where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy (Proxy(Proxy))

import Data.Function (id)
import GHC.TypeLits

vfun :: forall (a :: k) -> Proxy a -> ()
vfun _ _ = ()

f1 :: Maybe a -> ()
f1 (Just @a (a :: a)) = vfun a Proxy
  -- Punning error (term name in local env,
  --                type name in local env)

b :: ()
b = ()

f2 :: forall c. c -> ()
f2 @b (_ :: b) = vfun b Proxy
  -- Punning error (term name in global env,
  --                type name in local env)

f3 :: forall c. c -> ()
f3 @b (_ :: b) = vfun T23738_fail_pun.b Proxy
  -- No punning error, module qualification makes this unambiguous

f4 :: forall b. b -> ()
f4 @id (_ :: id) = vfun id Proxy
  -- Punning error (imported term name in global env,
  --                type name in local env)

type (#) :: k -> k -> k
type a # b = a

f5 :: (a -> a -> a) -> ()
f5 (#) = vfun (#) Proxy
  -- Punning error (term name in local env,
  --                type name in global env)

f6 :: ()
f6 = vfun (+) Proxy
  -- Punning error (imported term name in global env,
  --                imported type name in global env)