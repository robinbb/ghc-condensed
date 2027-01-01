{-# LANGUAGE Haskell2010 #-}
-- | `import safe` of an Unsafe module is an error in a marked module, also
-- where an extension that is on has already ended safe inference. Each of
-- the four modules is rejected.
module SafeImport01 where

import SafeImport01_B ()
import SafeImport01_C ()
import SafeImport01_D ()
import SafeImport01_E ()
