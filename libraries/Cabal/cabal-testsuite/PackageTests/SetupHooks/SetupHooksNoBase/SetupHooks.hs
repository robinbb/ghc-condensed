
module SetupHooks ( setupHooks ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.Simple.SetupHooks ( SetupHooks, noSetupHooks )

setupHooks :: SetupHooks
setupHooks = noSetupHooks
