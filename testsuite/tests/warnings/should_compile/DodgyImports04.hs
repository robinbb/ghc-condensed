
module DodgyImports04 where

import Control.Applicative (type Applicative (type ..))  -- dodgy: no associated types
import Data.Either (type Either (type ..))               -- dodgy: not a class

import Data.Proxy (type Proxy(type ..))                  -- dodgy: not a class

-- the imports are the test, each an error; an unused import is an error too,
-- so each carries a use
_a :: Applicative f => f () -> f ()
_a x = x
_e :: Either () () -> ()
_e _ = ()
_p :: Proxy () -> ()
_p _ = ()
