module ModuleA (getMessage) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- | Return a simple greeting message
getMessage :: String
getMessage = "Hello from package-a!"
