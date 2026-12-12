{-# LANGUAGE UndecidableInstances #-}

module SilentParametersOverlapping where 

import Prelude (undefined)

class C a where 
  c :: a -> () 

class C a => B a where 
  b :: a -> () 

instance C [a] where 
  c _ = () 

instance {- silent: C [(a,b)] => -} B [(a,b)] where 
  b _ = c [(undefined,undefined)]
  -- We get wanted: C [(gamma, delta)], 
  -- and gamma,delta are unconstrained
  -- We can apply the C [a] instance without difficulty, but
  --  that fails due to silent dfun parameters
