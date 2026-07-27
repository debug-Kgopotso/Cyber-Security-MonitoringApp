package model;

import ejb.sb.UserFacadeLocal;
import ejb.bl.User;
import java.util.Date;
import java.util.List;
import javax.ejb.EJB;
import javax.ejb.Stateless;

@Stateless
public class UserService {

    @EJB
    private UserFacadeLocal userFacade;

    public User createUser(User user) {
        user.setCreatedAt(new Date());
        user.setPasswordStrength(checkPasswordStrength(user.getPassword()));
        userFacade.create(user);
        return user;
    }

    public User findUserByUsername(String username) {
        List<User> users = userFacade.findAll();
        for (User user : users) {
            if (user.getUsername().equals(username)) {
                return user;
            }
        }
        return null;
    }

    public User findUserById(Long id) {
        return userFacade.find(id);
    }

    public List<User> findAllUsers() {
        return userFacade.findAll();
    }

    public List<User> findUsersByRole(String role) {
        List<User> allUsers = userFacade.findAll();
        List<User> filteredUsers = new java.util.ArrayList<>();
        for (User user : allUsers) {
            if (role.equals(user.getRole())) {
                filteredUsers.add(user);
            }
        }
        return filteredUsers;
    }

    public User updateUser(User user) {
        userFacade.edit(user);
        return user;
    }

    public void updateLastLogin(Long userId) {
        User user = findUserById(userId);
        if (user != null) {
            user.setLastLogin(new Date());
            userFacade.edit(user);
        }
    }

    public void incrementFailedAttempts(Long userId) {
        User user = findUserById(userId);
        if (user != null) {
            int attempts = user.getFailedLoginAttempts() != null ? user.getFailedLoginAttempts() : 0;
            user.setFailedLoginAttempts(attempts + 1);
            if (attempts + 1 >= 5) {
                user.setLocked(true);
            }
            userFacade.edit(user);
        }
    }

    public boolean authenticate(String username, String password) {
        User user = findUserByUsername(username);
        if (user != null && user.isActive() && !user.isLocked()) {
            if (user.getPassword().equals(password)) {
                user.setFailedLoginAttempts(0);
                userFacade.edit(user);
                return true;
            }
        }
        return false;
    }

    private String checkPasswordStrength(String password) {
        int strength = 0;
        if (password.length() >= 8) {
            strength++;
        }
        if (password.matches(".*[a-z].*")) {
            strength++;
        }
        if (password.matches(".*[A-Z].*")) {
            strength++;
        }
        if (password.matches(".*[0-9].*")) {
            strength++;
        }
        if (password.matches(".*[$@#&!].*")) {
            strength++;
        }

        if (strength <= 2) {
            return "weak";
        } else if (strength <= 3) {
            return "medium";
        } else {
            return "strong";
        }
    }
}
