module ModuleB (getEnhancedMessage) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import ModuleA (getMessage)

-- | Return an enhanced message that uses ModuleA's functionality
getEnhancedMessage :: String
getEnhancedMessage = getMessage ++ " Enhanced by package-b!"
