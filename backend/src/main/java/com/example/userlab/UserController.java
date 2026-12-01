package com.example.userlab;

import java.net.URI;
import java.util.List;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "用户管理", description = "用户表 CRUD 接口，路径统一以 /api/users 开头")
@RestController
@RequestMapping("/api/users")
public class UserController {
  private final UserService service;

  public UserController(UserService service) { this.service = service; }

  @Operation(summary = "查询全部用户")
  @GetMapping
  public List<User> list() { return service.list(); }

  @Operation(summary = "按 id 查询用户", description = "id 必须已存在，否则返回 404")
  @ApiResponse(responseCode = "404", description = "用户不存在")
  @GetMapping("/{id}")
  public User get(@PathVariable Long id) { return service.get(id); }

  @Operation(summary = "新增用户", description = "只提交 name、email，id 由数据库生成")
  @ApiResponse(responseCode = "201", description = "创建成功，Location 指向新资源")
  @ApiResponse(responseCode = "400", description = "name 为空或 email 格式不合法")
  @PostMapping
  public ResponseEntity<User> create(@Valid @RequestBody User user) {
    User created = service.create(user);
    return ResponseEntity.created(URI.create("/api/users/" + created.getId())).body(created);
  }

  @Operation(summary = "按 id 更新用户", description = "整条替换 name 与 email")
  @ApiResponse(responseCode = "404", description = "用户不存在")
  @ApiResponse(responseCode = "400", description = "name 为空或 email 格式不合法")
  @PutMapping("/{id}")
  public User update(@PathVariable Long id, @Valid @RequestBody User user) {
    return service.update(id, user);
  }

  @Operation(summary = "按 id 删除用户", description = "删除成功返回 204，无响应体")
  @ApiResponse(responseCode = "204", description = "删除成功")
  @ApiResponse(responseCode = "404", description = "用户不存在")
  @DeleteMapping("/{id}")
  public ResponseEntity<Void> delete(@PathVariable Long id) {
    service.delete(id);
    return ResponseEntity.noContent().build();
  }
}
