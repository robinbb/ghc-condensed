{-# LANGUAGE GADTs                      #-}
{-# LANGUAGE TypeFamilies               #-}

module T5716a where


import Prelude  -- prelude-imports: no dump; list the names by hand

data family DF a 
data instance DF a = Bar (Bar a)

