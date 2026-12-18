-- !!! scoping in list comprehensions right way 'round?
-- a bug reported by Jon Hill
--
module ShouldSucceed where

import Data.Bool (Bool(True))

x = [[True]]
xs :: [Bool]
xs = [x'' | x' <- x, x'' <- x']
