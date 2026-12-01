
module DodgyImports04 where

import Control.Applicative (type Applicative (type ..))  -- dodgy: no associated types
import Data.Either (type Either (type ..))               -- dodgy: not a class

import Data.Proxy (type Proxy(type ..))                  -- dodgy: not a classimport Data.Proxy (type Proxy(data ..))                  -- ok

-- an unused import is an error: each import carries a use, and the type
-- wildcard import of Proxy comes first so that it is the one credited with
-- the type
_a :: Applicative f => f () -> f ()
_a x = x
_e :: Either () () -> ()
_e _ = ()
_p :: Proxy () -> ()
_p _ = ()
