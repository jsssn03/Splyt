package com.spbill.splyt.controller;

import com.spbill.splyt.mapper.UserMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/user")
@CrossOrigin
public class UserController {

    @Autowired
    private UserMapper userMapper;

    @GetMapping("/friends")
    public List<Map<String, Object>> getFriends() {
        return userMapper.findFriendsOfUser();
    }
}