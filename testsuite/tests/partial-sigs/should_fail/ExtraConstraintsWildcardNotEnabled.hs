module ExtraConstraintsWildcardNotEnabled where


import Prelude  -- prelude-imports: no dump; list the names by hand

show' :: _ => a -> String
show' x = show x

-- with the PartialTypeSignatures extension enabled this would lead to the
-- type Show a => a -> String
