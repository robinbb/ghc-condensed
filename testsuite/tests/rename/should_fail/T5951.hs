module T5951 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class A a 
class B b
class C c

instance
       A =>
       B =>
       C where
         foo = undefined
