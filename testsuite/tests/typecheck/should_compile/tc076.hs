-- !!! scoping in list comprehensions right way 'round?
-- a bug reported by Jon Hill
--
module ShouldSucceed where

import Prelude

x = [[True]]
xs :: [Bool]
xs = [x'' | x' <- x, x'' <- x']
