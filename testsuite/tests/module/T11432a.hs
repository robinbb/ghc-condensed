{-
We expect to get a suggestion to add 'type' keyword
and enable TypeOperators extension.
-}

{-# LANGUAGE TypeOperators #-}
module T11432a ((-.->)()) where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype (f -.-> g) a = Fn { apFn :: f a -> g a }

(-.->) = id
