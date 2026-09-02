package com.spbill.splyt.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;
import java.util.List;
import java.util.Map;

@Mapper
public interface UserMapper {
    @Select("SELECT id, username, email FROM t_user WHERE id != 1")
    List<Map<String, Object>> findFriendsOfUser();
}